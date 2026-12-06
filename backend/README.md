# Backend de Imperium Cross

API Java 17 con Spring Boot y Gradle, basada en el proyecto `backend` compartido. Usa Spring MVC, JDBC y el driver JDBC de Microsoft para SQL Server.

## Requisitos

- JDK 17
- Gradle 9.8.2 (o usa el wrapper `gradlew.bat` incluido)
- SQL Server accesible desde el proceso de Spring Boot

## Configuración local en PowerShell

Configura las variables en la terminal o en la configuración de ejecución del IDE. No pongas credenciales en el código ni en variables `NEXT_PUBLIC_*`.

```powershell
$env:DB_URL = "jdbc:sqlserver://localhost:1433;databaseName=Imperiumcross-bd;encrypt=true;trustServerCertificate=true"
$env:DB_USERNAME = "usuario_de_aplicacion"
$env:DB_PASSWORD = "contraseña_local"
$env:APP_CORS_ALLOWED_ORIGINS = "http://localhost:3000"
.\gradlew.bat bootRun
```

`ic_app` es un **login SQL** (usuario y contraseña), no autenticación de Windows: SSMS puede entrar con tu cuenta de Windows sin pedir contraseña, pero la API siempre se conecta como `ic_app`. En una copia local puedes dejar los valores por defecto en `src/main/resources/application.properties` (archivo ignorado por Git) en lugar de definir las variables en cada terminal.

La URL de ejemplo presupone SQL Server escuchando en el puerto TCP 1433. Ajusta host, puerto, instancia y autenticación a la instalación local. `trustServerCertificate=true` es solo para desarrollo local; en producción configura TLS con un certificado de confianza. Usa un login dedicado de SQL Server con permisos mínimos, no `sa`.

## Protección de endpoints

La API usa Spring Security con autenticación HTTP Basic: cada solicitud protegida debe incluir una cuenta activa de `dbo.Usuario`, usando su correo y contraseña. El backend obtiene el rol desde `dbo.Rol`. `GET /api/auth/me` devuelve la identidad autenticada y `GET /api/resumen` es exclusivo de Administración.

Los usuarios semilla existentes pueden tener la contraseña guardada en texto plano, mientras que las cuentas nuevas usan BCrypt. Para permitir la transición, la primera autenticación correcta de una contraseña antigua actualiza `dbo.Usuario.contrasena` a un hash BCrypt. **Este es el único cambio de datos que hace la seguridad**: actualiza una fila existente al iniciar sesión, no crea tablas ni columnas y no requiere ejecutar scripts SQL. Anota este comportamiento al probarlo con la base compartida. No se registran contraseñas en logs.

`GET /actuator/health` es público y solo devuelve el estado. `POST /api/inscripciones` y `GET /api/inscripciones/opciones` también son públicos para permitir el registro inicial; sus campos se validan y las demás operaciones no declaradas se deniegan.

| Operación                                                   | Roles permitidos                                                                              |
| ----------------------------------------------------------- | --------------------------------------------------------------------------------------------- |
| Consultar identidad autenticada (`/api/auth/me`)            | Cualquier usuario autenticado                                                                 |
| Consultar resumen (`/api/resumen`)                          | Administrador                                                                                 |
| Crear inscripción pública (`/api/inscripciones`)            | Público; valida los datos y registra el código de aprobación                                  |
| Opciones de inscripción (`GET /api/inscripciones/opciones`) | Público; horarios con cupo y sesiones semanales de cada plan                                  |
| Olvidé mi contraseña (`POST /api/auth/recuperacion/*`)      | Público; respuesta idéntica exista o no la cuenta                                             |
| Consultar ejercicios, planes y productos                    | Administrador, Recepción, Entrenador y Cliente                                                |
| Consultar y gestionar usuarios (`/api/usuarios/**`)         | Administrador                                                                                 |
| Consultar, crear o editar clientes                          | Administrador y Recepción                                                                     |
| Desactivar clientes                                         | Administrador                                                                                 |
| Consultar y gestionar matrículas, pagos y asistencia        | Administrador y Recepción                                                                     |
| Crear, editar o desactivar planes y productos               | Administrador                                                                                 |
| Consultar rutinas y ejercicios                              | Administrador y Entrenador                                                                    |
| Crear rutinas                                               | Administrador y Entrenador                                                                    |
| Editar o desactivar rutinas                                 | Administrador; Entrenador solo si la rutina no está asignada a clientes de otros entrenadores |
| Gestionar horarios y reservas                               | Administrador                                                                                 |
| Sección nutricional (`/api/nutricion/**`)                   | Cliente                                                                                       |
| Sus propios datos (`/api/socio/**`)                         | Cliente (perfil, pagos, rutina y renovación; el cliente se toma de la sesión)                 |
| Sus clientes y seguimiento (`/api/entrenador/**`)           | Entrenador (solo clientes con una asignación de rutina activa con él)                         |
| Registrar ventas (`POST /api/ventas`)                       | Administrador y Recepción; la venta queda a nombre del usuario autenticado                    |
| Imágenes de productos y ejercicios                          | Administrador, Recepción, Entrenador y Cliente                                                |
| Crear ejercicios (`POST /api/ejercicios`)                   | Administrador y Entrenador                                                                    |
| Foto propia (`GET /api/auth/me/foto`)                       | Cualquier usuario autenticado                                                                 |

La respuesta para una solicitud sin credenciales válidas es `401`; si la cuenta está autenticada pero su rol no tiene permiso, es `403`. Los errores internos conservan su código real (`400`, `409`, `500`…); si SQL Server no está disponible, la API responde `503` con un mensaje legible y la causa queda en el log. El entrenador solo recibe nombres de clientes asignados a él en `GET /api/rutinas`. Las reservas siguen limitadas a Administración porque sus operaciones aceptan IDs de membresía/reserva sin comprobar propiedad de socio; no se deben habilitar para Cliente hasta implementar esa comprobación.

En la raíz del frontend, crea `.env.local` si aún no existe y genera una clave local aleatoria:

```powershell
if (-not (Test-Path .env.local)) {
    node -e "const fs=require('node:fs');const crypto=require('node:crypto');fs.writeFileSync('.env.local','BACKEND_API_BASE_URL=http://127.0.0.1:8080\nAPP_AUTH_SESSION_KEY='+crypto.randomBytes(32).toString('base64')+'\n')"
}
```

No sobrescribas un `.env.local` existente ni lo subas a Git. Si la clave cambia, las sesiones actuales dejarán de funcionar; reinicia Next.js después de modificarla.

El formulario Next.js valida el correo y contraseña contra `dbo.Usuario`. Next.js conserva la credencial Basic cifrada en una cookie `HttpOnly`, `SameSite=Lax` de ocho horas y la reenvía al backend desde un proxy del mismo origen; el navegador no guarda ni recibe la contraseña. `APP_AUTH_SESSION_KEY` debe contener una clave aleatoria de 32 bytes en Base64 y configurarse solo en el servidor. No reutilices esa clave entre entornos. El proxy exige el mismo origen para operaciones que modifican datos.

`src/main/resources/application.properties` limita el servidor a `127.0.0.1` por defecto. `SERVER_ADDRESS` permite cambiarlo explícitamente; mantenlo local en desarrollo y usa HTTPS y gestión segura de claves antes de exponer la aplicación.

Para permitir el CRUD de clientes y registrar/confirmar pagos, el usuario SQL de la aplicación necesita lectura de roles/clientes/membresías/planes/pagos y escritura en `Usuario`, `Cliente`, `Membresia` y `Pago`:

```sql
USE [Imperiumcross-bd];
GO
GRANT SELECT ON OBJECT::dbo.Rol TO [ic_app];
GRANT SELECT ON OBJECT::dbo.Usuario TO [ic_app];
GRANT SELECT ON OBJECT::dbo.Cliente TO [ic_app];
GRANT SELECT ON OBJECT::dbo.Membresia TO [ic_app];
GRANT SELECT, INSERT, UPDATE ON OBJECT::dbo.PlanMembresia TO [ic_app];
GRANT SELECT, INSERT, UPDATE, DELETE ON OBJECT::dbo.HorarioEntrenador TO [ic_app];
GRANT SELECT, INSERT, UPDATE ON OBJECT::dbo.ReservaEntrenamiento TO [ic_app];
GRANT SELECT, INSERT, UPDATE ON OBJECT::dbo.SesionEntrenamiento TO [ic_app];
GRANT INSERT ON OBJECT::dbo.Usuario TO [ic_app];
GRANT INSERT ON OBJECT::dbo.Cliente TO [ic_app];
GRANT UPDATE ON OBJECT::dbo.Usuario TO [ic_app];
GRANT UPDATE ON OBJECT::dbo.Cliente TO [ic_app];
GRANT INSERT ON OBJECT::dbo.Membresia TO [ic_app];
GRANT UPDATE ON OBJECT::dbo.Membresia TO [ic_app];
GRANT SELECT ON OBJECT::dbo.Pago TO [ic_app];
GRANT INSERT ON OBJECT::dbo.Pago TO [ic_app];
GRANT UPDATE ON OBJECT::dbo.Pago TO [ic_app];
GRANT SELECT, INSERT ON OBJECT::dbo.Asistencia TO [ic_app];
GRANT SELECT, INSERT, UPDATE ON OBJECT::dbo.Producto TO [ic_app];
GRANT SELECT, INSERT, UPDATE ON OBJECT::dbo.Inventario TO [ic_app];
GRANT SELECT, INSERT, UPDATE, DELETE ON OBJECT::dbo.Rutina TO [ic_app];
GRANT SELECT, INSERT, UPDATE, DELETE ON OBJECT::dbo.DetalleRutina TO [ic_app];
GRANT SELECT, INSERT ON OBJECT::dbo.Ejercicio TO [ic_app];
GRANT SELECT, INSERT, UPDATE ON OBJECT::dbo.AsignacionRutina TO [ic_app];
GO
```

Ejecuta estos `GRANT` como administrador de SQL Server en SSMS; no cambian tablas ni datos. Los scripts SQL se mantienen en `C:\Users\Ariana\Downloads\IC\ImperiumCross\bd`, en la carpeta `bd` del proyecto. Después de crear la base y sus tablas, ejecuta los scripts `10_ClienteObjetivoEntrenador.sql`, `11_AgendaEntrenadores.sql` y `12_ReservasEntrenamiento.sql` en ese orden. Después ejecuta `14_Nutricion.sql` (tablas `RegistroComida` e `IngredienteComida`) y `15_SeguimientoCliente.sql` (tabla `NotaSeguimiento` para el seguimiento del entrenador); ambos están en `bd`, solo crean lo que falta y dan los permisos a `ic_app`. `17_HorarioPendienteYRecuperacion.sql` crea `HorarioPendiente` y da a `ic_app` permisos sobre `RecuperacionContrasena` (creada por el script 09). `16_FotosPerfilDemo.sql` es opcional: carga las fotos de los usuarios semilla en `Usuario.foto`, sin reemplazar fotos ya subidas; quien no tenga foto ve sus iniciales en la cabecera. Si los ejecutas con `sqlcmd`, usa la opción `-I` (QUOTED_IDENTIFIER), necesaria por el índice filtrado de `Pago`. Ejecuta también `13_PagoCodigoOperacion.sql` desde `backend/src/main/resources/sql`; agrega la referencia única y asigna referencias demo a pagos pendientes antiguos. El paso 10 agrega el objetivo del cliente y el entrenador de rutina; el 11 agrega reglas horarias a los planes y crea `HorarioEntrenador`; el 12 crea las reservas recurrentes, las sesiones fechadas y los índices contra dobles reservas. Estos archivos solo preparan cambios: deben abrirse y ejecutarse explícitamente en SSMS. No asignes `db_owner`.

Por defecto, la API solo escucha en `127.0.0.1`. Mantenla local durante desarrollo; para exponerla en una red se requiere HTTPS y gestión segura de credenciales.

## Comprobación

Con la API en ejecución:

```powershell
Invoke-RestMethod http://localhost:8080/actuator/health
```

`UP` indica que la aplicación y su conexión JDBC están disponibles. El endpoint de salud no expone detalles internos.

## Lectura de clientes

`GET http://localhost:8080/api/clientes` devuelve clientes con sus datos de usuario y la membresía más reciente, si existe. `GET /api/planes` devuelve los planes con descripción, precio, duración, horas de entrenamiento semanales y periodo de cambio de horario. Administración puede crear planes con `POST /api/planes` y editarlos o desactivarlos con `PUT /api/planes/{id}`. Los planes se desactivan en vez de eliminarse; si un plan ya tiene matrículas asociadas, no se puede renombrar. Cambiar precio, duración o reglas de entrenamiento no modifica importes ni fechas guardados en membresías existentes. La pantalla Agregar/Editar cliente solo administra datos personales; las membresías y sus pagos se registran desde Matrículas.

`POST /api/clientes` crea un usuario con rol `Cliente` y su registro de cliente en una transacción. Genera un secreto aleatorio que no se muestra ni se envía, y guarda su hash BCrypt como valor temporal hasta implementar el envío seguro de credenciales. La cuenta creada todavía no puede iniciar sesión. `PUT /api/clientes/{id}` actualiza datos personales. `DELETE /api/clientes/{id}` desactiva usuario y cliente sin borrar su historial. DNI y correo duplicados se rechazan.

`POST /api/inscripciones` crea el usuario, cliente, membresía y pago dentro de una transacción. Para Tarjeta o Yape exige un código de aprobación único de 6 dígitos, lo guarda en `dbo.Pago.codigo_operacion` y registra el pago como Pagado, activando la membresía (o programándola si su fecha de inicio es futura). Efectivo conserva el pago Pendiente para confirmación presencial.

La inscripción también recibe `horarios` (`[{ "diaSemana": 1-6, "horaInicio": "HH:mm:ss" }]`, uno por día y como máximo `PlanMembresia.horas_entrenamiento_semana`). Con Tarjeta o Yape, después de confirmar el pago se reserva cada horario con la misma lógica de `POST /api/reservas`: se elige un entrenador con turno libre (`HorarioEntrenador`) y se crean `ReservaEntrenamiento` y sus `SesionEntrenamiento` semanales hasta el vencimiento. Si un horario ya no tiene cupo, responde 409 y se revierte toda la inscripción (no queda usuario ni pago). En Efectivo los horarios quedan en `HorarioPendiente` (script 17) y no aparecen en ninguna agenda: cuando recepción confirma el cobro (`POST /api/pagos/{id}/confirmar`), se reservan automáticamente. La respuesta indica cuántos se reservaron (`reservasCreadas`) y cuáles ya no tenían cupo (`horariosSinCupo`), que Administración asigna en Reservas; el pago se confirma igual. Cancelar la membresía pendiente descarta sus horarios pendientes. `GET /api/inscripciones/opciones` devuelve al formulario los horarios con cupo para los próximos 30 días y las sesiones semanales de cada plan, así el formulario ya no usa horarios fijos. `GET /api/membresias` incluye el código y el dashboard solo muestra códigos de seis dígitos. `POST /api/membresias` y los cambios de plan mantienen sus referencias internas `IC-...`; `POST /api/pagos/{id}/confirmar` confirma los pagos pendientes.

`PUT /api/membresias/{id}/cambiar-plan` registra un plan nuevo sin borrar el historial. Acepta `idPlan`, `metodoPago` y `vigencia` (`Inmediato` o `AlVencimiento`). El cambio inmediato anula el pago pendiente y cancela el registro anterior antes de crear la nueva membresía y su pago pendiente; no se permite si el pago anterior ya fue Pagado. Para membresías pagadas solo se puede programar el plan nuevo para el día posterior al vencimiento actual. `POST /api/membresias/{id}/cancelar` cancela una membresía no pagada y anula su pago pendiente. Una membresía pagada no puede darse de baja hasta gestionar un reembolso por separado; la API no procesa reembolsos.

`GET /api/asistencias?fecha=YYYY-MM-DD` lista los ingresos de esa fecha. `POST /api/asistencias` recibe `idCliente`, registra la hora del servidor y rechaza clientes inactivos, membresías sin pago confirmado o fuera de vigencia, y segundos ingresos del mismo día. El registro y la validación de duplicados ocurren en una transacción serializable.

`GET /api/productos` devuelve el catálogo junto con el stock y el mínimo de inventario. `POST /api/productos` crea el producto y su fila de inventario dentro de una transacción; `PUT /api/productos/{id}` actualiza ambos y `DELETE /api/productos/{id}` desactiva el producto sin borrarlo. El inventario administrativo y el punto de venta están conectados: `POST /api/ventas` registra `Venta`, `DetalleVenta` y `Boleta`, descuenta stock y guarda como vendedor al usuario autenticado. El esquema actual no almacena movimientos de stock.

## Portal del socio y del entrenador

- `GET /api/socio/perfil`, `GET /api/socio/pagos` y `GET /api/socio/rutina` devuelven los datos del socio autenticado; nunca reciben un id de cliente.
- `POST /api/socio/renovacion` (`metodoPago`: Yape o Tarjeta, `codigoAprobacion`: 6 dígitos) renueva el plan actual. Si la membresía sigue vigente, la nueva empieza al día siguiente del vencimiento (Programada); si venció, empieza hoy. Se rechaza si ya hay un pago pendiente o una renovación programada. Como en la inscripción, el código de aprobación no se verifica contra un banco.
- `GET /api/socio/horarios` devuelve los horarios activos del socio con su entrenador y su próxima sesión.
- `GET /api/entrenador/sesiones` devuelve la agenda del entrenador (sesiones reservadas de los próximos 14 días).
- `GET /api/entrenador/clientes` lista los clientes asignados al entrenador con su rutina, membresía y última nota.
- `GET|POST /api/entrenador/clientes/{id}/seguimiento` y `PUT /api/entrenador/seguimiento/{idNota}` gestionan las notas de `NotaSeguimiento`; un entrenador solo edita sus propias notas.

`GET /api/ejercicios` lista los ejercicios activos. `GET /api/rutinas` lista rutinas con sus ejercicios y clientes. `POST /api/rutinas` crea una rutina con objetivo y ejercicios; `PUT /api/rutinas/{id}` la actualiza y `DELETE /api/rutinas/{id}` la desactiva. Los detalles admiten series y repeticiones o una duración, para conservar ejercicios por tiempo como la plancha. Al crear un cliente o cambiar su objetivo, se busca la rutina activa de ese objetivo y se asigna un entrenador activo con menos asignaciones vigentes. Si no existe esa rutina o no hay entrenadores activos, la operación se rechaza. Esa asignación de rutina sigue distribuyéndose por carga, no por disponibilidad horaria.

`GET /api/horarios/entrenadores` devuelve entrenadores activos y sus turnos recurrentes. `PUT /api/horarios/entrenadores/{idEntrenador}` reemplaza sus turnos semanales; admite lunes a sábado, rechaza intervalos invertidos y turnos que se superponen, y deja el domingo libre. Administración configura horarios en `/admin/horarios`.

El backend de reservas requiere el script `12_ReservasEntrenamiento.sql`:

- `GET /api/reservas/disponibilidad/{idMembresia}` calcula horarios de 60 minutos disponibles para las ocurrencias futuras que quedan en la membresía. Devuelve también el límite semanal y cuántas reservas recurrentes quedan permitidas.
- `POST /api/reservas` recibe `idMembresia`, `diaSemana` (1=lunes a 6=sábado) y `horaInicio`. El servidor valida membresía pagada/vigente y cliente activo, vuelve a comprobar disponibilidad dentro de una transacción serializable, asigna automáticamente un entrenador con turno libre y crea una ocurrencia fechada por cada semana restante.
- `GET /api/reservas` lista las reservas para administración. `GET /api/reservas/{idReserva}/disponibilidad-cambio` comprueba si el plan permite cambiar y devuelve nuevos horarios libres. `PUT /api/reservas/{idReserva}` cambia el día/hora recurrente, reasigna automáticamente un entrenador y reemplaza solo las sesiones futuras; las sesiones pasadas se conservan. `DELETE /api/reservas/{idReserva}` cancela la recurrencia y sus sesiones futuras.

La creación y el cambio están protegidos contra concurrencia con un bloqueo transaccional de agenda y restricciones únicas en SQL Server. Administración gestiona las reservas desde `/admin/reservas`.

El vencimiento se calcula con `fecha_inicio + duracion_dias`; cada renovación o cambio de plan crea un registro nuevo, preservando el historial. Los métodos admitidos son Yape, Tarjeta y Efectivo. Los pagos pendientes se confirman después del cobro presencial/verificado; esta API no procesa cargos bancarios. La gestión conectada está disponible en Matrículas y pagos para recepción y administración. Administración → Membresías gestiona el catálogo SQL de planes.

El frontend consume los endpoints protegidos a través del proxy autenticado de Next.js. La inscripción usa un proxy de mismo origen sin sesión, limitado a `POST /api/inscripciones` y `GET /api/inscripciones/opciones`. Configura `BACKEND_API_BASE_URL` en el entorno privado de Next.js si la API no está en `http://127.0.0.1:8080`; no uses una variable `NEXT_PUBLIC_*` para la dirección del backend.

## Olvidé mi contraseña

- `POST /api/auth/recuperacion/solicitar` (`{ "correo" }`, público) crea un enlace y lo envía por correo. Responde siempre lo mismo, exista o no la cuenta, y acepta una solicitud por minuto por cuenta.
- `POST /api/auth/recuperacion/restablecer` (`{ "token", "contrasena" }`, público) cambia la contraseña si el enlace está vigente; después el enlace deja de servir.
- En `RecuperacionContrasena` solo se guarda el hash SHA-256 del token; vence a los 30 minutos (`PASSWORD_RESET_MINUTES`) y pedir uno nuevo invalida los anteriores.
- El correo sale de Gmail (`spring.mail.*`). La cuenta tiene verificación en dos pasos, así que `MAIL_PASSWORD` debe ser una **contraseña de aplicación** de 16 letras (Cuenta de Google → Seguridad → Contraseñas de aplicaciones), nunca la clave normal. Configúrala en `application.properties` (ignorado por git) o como variable de entorno. Sin ella no se envía nada y el enlace queda en el log, solo para pruebas locales.
- `APP_FRONTEND_URL` (por defecto `http://localhost:3000`) es la dirección que va en el enlace; en producción debe ser el dominio real.

## Alcance actual y siguiente paso

Los endpoints operan sobre las tablas existentes `Rol`, `Usuario`, `Cliente`, `Membresia`, `PlanMembresia`, `Pago`, `Asistencia`, `Producto`, `Inventario`, `Rutina`, `DetalleRutina`, `Ejercicio` y `AsignacionRutina`, más las columnas y tablas añadidas por los scripts 10, 11, 12 y `13_PagoCodigoOperacion.sql`. Ejecuta este último una vez en SSMS antes de iniciar el backend; es idempotente y agrega la referencia única a los pagos pendientes existentes. Los clientes creados por Administración todavía necesitan un proceso seguro para recibir o restablecer su contraseña.

La carpeta `bd` (en la raíz del proyecto) contiene el DDL; `01_CrearBd.sql` crea la base `Imperiumcross-bd`. La configuración de ejemplo apunta a esa base. Verifica que la base esté creada y que el usuario de aplicación tenga permisos de lectura antes de iniciar la API.

## Sección nutricional

Solo rol Cliente. El cliente se toma del usuario autenticado; un registro de otro socio responde `404`.

| Método y ruta                                            | Respuesta                                         |
| -------------------------------------------------------- | ------------------------------------------------- |
| `GET /api/nutricion/metas`                               | Metas diarias                                     |
| `GET /api/nutricion/comidas?fecha=AAAA-MM-DD`            | Comidas guardadas; `fecha` opcional, hora de Perú |
| `POST /api/nutricion/analisis` (multipart, campo `foto`) | Análisis `Pendiente`                              |
| `POST /api/nutricion/analisis/{id}/guardar`              | Comida guardada                                   |
| `DELETE /api/nutricion/comidas/{id}`                     | `204`, borrado lógico                             |
| `GET /api/nutricion/comidas/{id}/imagen`                 | Foto (JPEG de 1280 px, sin EXIF)                  |

| Código | Caso                                                                |
| ------ | ------------------------------------------------------------------- |
| `400`  | Foto vacía, de más de 5 MB o no JPEG/PNG/WebP; id o fecha inválidos |
| `403`  | Rol distinto de Cliente o cliente inactivo                          |
| `404`  | Registro inexistente o de otro socio                                |
| `422`  | La foto no es comida                                                |
| `503`  | IA no disponible: límite superado, error o respuesta inválida       |

- Tablas: `docs/nutricion-bd-propuesta.sql` (propuesta; revisar y ejecutar en SSMS).
- Los análisis `Pendiente` de más de 24 h se borran al analizar otra foto.
- En el plan gratuito de Gemini, Google puede usar las fotos enviadas; la pantalla lo avisa.

### Variables de entorno

| Variable                                    | Por defecto | Uso                                                       |
| ------------------------------------------- | ----------- | --------------------------------------------------------- |
| `NUTRITION_AI_PROVIDER`                     | `simulated` | `simulated` o `gemini`                                    |
| `GEMINI_API_KEY`                            | —           | Key de Google AI Studio. Nunca en código ni en git        |
| `GEMINI_MODEL`                              | —           | ID exacto copiado de AI Studio, p. ej. `gemini-3.6-flash` |
| `GEMINI_READ_TIMEOUT_SECONDS`               | `60`        | Espera máxima de Gemini, de 5 a 300                       |
| `SPRING_SERVLET_MULTIPART_MAX_FILE_SIZE`    | `1MB`       | Usar `5MB`                                                |
| `SPRING_SERVLET_MULTIPART_MAX_REQUEST_SIZE` | `10MB`      | Usar `6MB`                                                |
| `NEXT_PUBLIC_NUTRITION_SOURCE` (frontend)   | `mock`      | `api` para usar este backend                              |

Con `gemini` sin key o sin modelo, se usa el simulado y se registra una advertencia.

### Probar con Postman

1. **Authorization** → **Basic Auth** con el correo y la contraseña de una cuenta Cliente.
2. `POST /api/nutricion/analisis` → **Body** → **form-data** → clave `foto` de tipo **File**.
3. Con el `id` devuelto: `POST /api/nutricion/analisis/{id}/guardar`.
4. `GET /api/nutricion/comidas`.

### Test real con Gemini (opcional)

Se omite si faltan las variables. La key y la foto no se guardan.

```powershell
$env:GEMINI_API_KEY = "<key>"
$env:GEMINI_MODEL = "<modelo>"
$env:GEMINI_TEST_PHOTO = "C:\ruta\comida.jpg"
.\gradlew.bat test --tests "*GeminiLiveIntegrationTest" --rerun
```

### Solución de problemas

| Síntoma                                                              | Solución                                                         |
| -------------------------------------------------------------------- | ---------------------------------------------------------------- |
| El test real se cuelga hasta el timeout tras cambiar de red o de VPN | `.\gradlew.bat --stop` y repetir                                 |
| `503` al analizar                                                    | Ver el motivo en el log: `Análisis nutricional no disponible: …` |
| Error al subir fotos de más de 1 MB                                  | Definir las variables `SPRING_SERVLET_MULTIPART_*`               |

## Planes oficiales

El catálogo oficial usa Plan Básico (S/ 39.99), Plan Premium (S/ 69.99) y Plan Pro (S/ 99.99), todos por 30 días. El paso `04_datosMembresiasPagos.sql` de la carpeta de scripts SQL mantiene ese catálogo para instalaciones de demostración nuevas.

La autenticación y autorización de la API se implementan en Spring Security y se complementan con la sesión cifrada de Next.js. El despliegue fuera de localhost requiere HTTPS, claves seguras y una revisión adicional de los flujos de invitación y recuperación.

-------implementaciones nuevas--------

- Se añadió Spring Security con autenticación HTTP Basic sin estado. Las rutas de API requieren credenciales y permisos según el rol; las solicitudes a rutas no reconocidas se deniegan. El endpoint de salud queda público.
- Los usuarios y roles se validan contra las tablas existentes de la base de datos. Se admiten contraseñas BCrypt y se convierten a BCrypt al iniciar sesión las cuentas semilla que aún tengan contraseña en texto plano. Esta conversión actualiza el registro del usuario; no crea ni modifica tablas.
- Se aplicaron restricciones por rol a las operaciones de usuarios, clientes, membresías, pagos, asistencia, productos, rutinas y horarios. El entrenador solo consulta clientes asignados a él y no puede modificar rutinas asignadas a clientes de otros entrenadores.
- Se configuró CORS para la API y el servidor escucha en `127.0.0.1` por defecto, configurable mediante `SERVER_ADDRESS`. Next.js autentica con las cuentas de la BD y reenvía las solicitudes mediante un proxy del mismo origen. `GET /api/resumen` permite únicamente rol Administrador.

Esta sección resume la implementación vigente.
