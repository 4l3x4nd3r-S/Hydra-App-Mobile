# ESTADO — Proyecto HYDRA (App móvil + Backend)

> **Archivo vivo.** Este documento es la fuente de verdad del trabajo en curso.
> Se actualiza **antes de empezar un cambio**, **después de cada cambio** y
> **antes de responder al usuario**.
>
> Proyecto móvil: `C:\Users\ALEXANDER_SUNI\Documents\PROYECTS\Hydra-App-Mobile`
> Backend: `C:\Users\ALEXANDER_SUNI\Documents\PROYECTS\Hydra_Backend`

- **Fecha de creación:** 2026-12-11
- **Última actualización:** 2026-12-11
- **Fase actual:** Análisis inicial terminado. Pendiente definir los cambios solicitados.

---

## 1. Reglas de trabajo acordadas

1. **Anotar primero:** antes de tocar código, escribir en este archivo el plan del
   paso que se va a ejecutar.
2. **Pasos pequeños:** cada paso debe ser acotado, verificable y con un resultado
   concreto (no hacer refactors gigantes de una sola vez).
3. **Actualizar después de cada cambio:** registrar en la bitácora qué se hizo,
   qué quedó pendiente, qué errores aparecieron y cuál es el siguiente paso.
4. **Actualizar antes de responder:** el estado del archivo debe reflejar la
   realidad del código en ese momento.
5. **No romper sin avisar:** si un cambio afecta el contrato API app ↔ backend,
   documentar ambos lados en este archivo.

---

## 2. Resumen ejecutivo

HYDRA es un sistema de gestión operativa para **EMAPAT S.A.** (Puerto Maldonado y
JASS El Triunfo). Tiene dos clientes:

- **App móvil Flutter** (`Hydra-App-Mobile`): la usa el gasfitero de campo para
  ejecutar O.S./O.T., incluso sin internet. El supervisor también puede entrar
  desde el celular a gestionar reclamos, cuadrillas, personal y catastro.
- **Backend FastAPI** (`Hydra_Backend`): API para la app y para la web del
  supervisor (`Catastro_Web`), con PostgreSQL/PostGIS, Supabase Storage y un
  modelo ML de riesgo de fuga.

La app móvil está **funcional y con pruebas verdes** (203 tests). El backend
tiene **17 archivos de prueba de integración**, pero requieren un PostgreSQL con
PostGIS local (no disponible en esta máquina al momento del análisis).

**Conclusión:** la base es sólida y el flujo offline-first está bien resuelto.
Antes de agregar funcionalidad conviene cerrar varias **brechas de contrato**
entre app y backend (chofer obsoleto vs. operador de retro, filtro por
especialidad, validación de suministro, manejo de errores de login). Están
detalladas en la sección 6.

---

## 3. Mapa de los proyectos

### 3.1 App móvil (`Hydra-App-Mobile`)

| Dato | Valor |
|---|---|
| Framework | Flutter 3.50.0 / Dart 3.14 |
| Versión | `2.0.2+13` |
| Arquitectura | Feature-first + capas `data` / `domain` / `ui` (Clean Architecture práctica) |
| Estado | `Provider` + `ChangeNotifier` (el README menciona BLoC, pero el código usa Provider) |
| Persistencia local | SQLite (`sqflite`) — base `hydra_offline.db`, versión 12 |
| HTTP | `dio` con interceptor JWT + refresh automático |
| Mapas | `flutter_map` + tiles CARTO |
| Archivos | PDF (`pdf`/`printing`), Excel (`excel_community`), compartir (`share_plus`) |
| Voz | `speech_to_text` |
| Firma | `signature` |
| Cámara/GPS | `image_picker`, `geolocator`, `location` |
| Tamaño aprox. | 109 archivos Dart propios (~18.100 líneas) + 39 archivos de test |

**Punto de entrada y navegación**

- `lib/main.dart`: construye manualmente dependencias (servicios → repositorios →
  casos de uso) y arranca `HydraApp`.
- `lib/app.dart`: `MultiProvider` + `MaterialApp`; `home: SessionGateView`.
- `lib/ui/features/auth/views/session_gate_view.dart`:
  - Sin sesión → `LoginView`.
  - `rol == GASFITERO` → `OsInboxView` (bandeja de campo).
  - Cualquier otro rol → `SupervisorView`.

**Flujo del gasfitero**

1. `OsInboxView` lista activas y archivadas; muestra cola local pendiente de
   sincronizar y permite refrescar/sincronizar.
2. Al abrir una orden, `OsExecutionView` muestra un formulario progresivo de
   **5 pasos**:
   1. Hora de inicio + ubicación GPS.
   2. Fotos del problema.
   3. Fotos de la solución.
   4. Trabajo ejecutado (obligatorio) + datos adicionales.
   5. Hora de fin + firma.
3. Cada paso se confirma explícitamente; al confirmar:
   - Paso 0: manda `POST /ordenes-servicio/{id}/ubicacion`.
   - Pasos 1–3: manda `POST /ordenes-servicio/{id}/avance` (fotos/trabajo) para
     que el supervisor lo vea en la web antes del cierre.
4. El cierre (`finalizar`) sube evidencias a Supabase, arma el reporte y lo
   encola si no hay red. La cola se reintenta al recuperar conectividad y al
   iniciar la app.
5. En O.T. (Distribución) la firma del jefe de cuadrilla es obligatoria; la
   conformidad del usuario es opcional.

**Flujo del supervisor (móvil)**

Pestañas: **Reclamos**, **O.S.**, **Cuadrillas**, **Personal**, **Catastro**.

- Crear reclamo con catálogos del backend (`FORMATO_RECLAMO`, `CANAL_RECLAMO`,
  `TIPO_PROBLEMA`, `ESTADO_RECLAMO`).
- Asignar un reclamo a una cuadrilla → crea la O.S.
- Ver O.S. activas/completadas y exportar las completadas a Excel.
- Crear/editar cuadrillas y cambiar principal/apoyos.
- Ver personal (solo lectura; no hay CRUD de usuarios en la app).
- Mapa de catastro: sectores (GeoJSON), válvulas/elementos de red y puntos de
  presión.

> La app **no crea O.T.** (las O.T. de Distribución se crean desde la web). Sí
> las ejecuta y las muestra.

**Offline-first (diseño actual)**

Tablas SQLite principales:

- `offline_sync_queue`: reporte final pendiente por O.S. (PK `os_id`).
- `assigned_orders_cache`: última bandeja recibida del servidor.
- `offline_order_starts`: inicios pendientes.
- `offline_order_locations`: ubicaciones pendientes.
- `offline_order_progress`: avances pendientes (fotos/trabajo).
- `uploaded_evidence`: evita volver a subir la misma foto.
- `session_store`: token, refresh token, nombre, rol, área, id, código.
- `theme_store`, `drafts` (borrador del formulario de ejecución).

Reintentos: `OsRepository.triggerSync()` reconcilia con el servidor, envía
inicios, ubicaciones, avances y cierres; los avances se serializan en una cola
para no pisarse.

### 3.2 Backend (`Hydra_Backend`)

| Dato | Valor |
|---|---|
| Framework | FastAPI 0.115 + Uvicorn |
| Python | 3.12 |
| ORM | SQLAlchemy 2.0 async (`asyncpg`) |
| Migraciones | Alembic (47 migraciones) |
| Validación | Pydantic v2 |
| BD | PostgreSQL 17 + PostGIS 3.3 (Supabase) |
| Auth | JWT (`python-jose`) + bcrypt |
| Storage | Supabase Storage (evidencias y archivos de origen) |
| ML | scikit-learn (`rf_model.pkl`) |
| Tamaño aprox. | 66 archivos Python (~6.200 líneas) |
| Prefijo API | `/api/v1` |

**Dominio principal**

- `Usuario`: rol `SUPERVISOR` / `GASFITERO`; cargo `GASFITERO` /
  `OPERADOR_RETROEXCAVADORA`; área `MANTENIMIENTO` / `DISTRIBUCION`; estado
  `ACTIVO` / `AUSENTE` / `RETIRADO`; `token_version` para invalidar sesiones.
- `Cuadrilla`: área, especialidad, personal con rol `GASFITERO_PRINCIPAL`,
  `GASFITERO_APOYO`, `OPERADOR_RETRO`.
- `Reclamo`: datos del solicitante, formato, tipo de problema, estado,
  `origen_solicitud` (interno vs. SYSCO), coordenadas.
- `OrdenServicio`: `tipo_orden` `OS` / `OT`, estados `ASIGNADO` / `EN_PROCESO` /
  `COMPLETADO` / `ANULADO`, snapshot del equipo, operador, evidencias, firmas,
  fechas y auditoría.
- `Sector`, `ElementoRed`, `PuntoPresion`, `RegistroPresion`,
  `ReclamoHistorico`, `AuditoriaEvento`, `IntentoLogin`, `TrabajoCarga`.

**Reglas de negocio relevantes**

- Solo el **gasfitero principal** inicia/finaliza una orden y sube sus
  evidencias. La orden guarda el equipo (`cuadrilla_snapshot`) y el operador al
  iniciar.
- Los supervisores solo ven/gestionan su **área** (Mantenimiento vs.
  Distribución).
- Toda escritura exige `SUPERVISOR`, salvo ejecutar una orden y subir sus
  evidencias.
- El estado del reclamo solo cambia por el flujo de la O.S.:
  `PENDIENTE → ASIGNADO → CERRADO`; anular devuelve a `PENDIENTE` (o
  `RECHAZADO` si es solicitud interna).
- Inicio y cierre son **idempotentes** para tolerar reintentos offline.
- Login: 5 intentos fallidos seguidos por código + IP → bloqueo 15 minutos.
- Logout/cambio de contraseña/rol/estado → invalida tokens (`token_version`).

**Endpoints principales (resumen)**

- Auth: `/auth/login`, `/auth/refresh`, `/auth/logout`, `/auth/me`.
- Usuarios: `/usuarios` (CRUD, solo supervisor).
- Reclamos: `/reclamos` (GET con sesión, POST/PATCH supervisor).
- Órdenes: `/ordenes-servicio` (GET), `/{id}/iniciar`, `/{id}/ubicacion`,
  `/{id}/avance`, `/{id}/finalizar`, `PATCH /{id}`, `/{id}/anular`.
- Órdenes de trabajo: `/ordenes-trabajo` (crear/listar/resumen/firma supervisor).
- Supervisor: `/supervisor/tecnicos`, `/tecnicos-disponibles`, `/cuadrillas`,
  `/elementos-red`, `/ordenes-servicio`, `/ordenes-servicio/internas`.
- Cuadrillas: `/cuadrillas`, `/{id}/personal`, `/{id}/operador`.
- Presión: `/puntos-presion`, `/registros-presion`, `/registros-presion/punto/{id}/ultimo`.
- Sectores/red: `/sectores`, `/elementos-red`.
- Uploads: `/uploads/evidencias`, `/uploads/dataloggers`, `/uploads/reclamos`.
- Catálogos: `/catalogos/operacion`; ML: `/ml/predict`; salud: `/health`.

---

## 4. Contrato de integración app ↔ backend

| Uso | Endpoint | Auth |
|---|---|---|
| Login | `POST /auth/login` | público |
| Renovar sesión | `POST /auth/refresh` | refresh token |
| Perfil | `GET /auth/me` | JWT |
| Bandeja de campo | `GET /ordenes-servicio` | JWT (gasfitero ve sus cuadrillas/operador) |
| Iniciar | `POST /ordenes-servicio/{id}/iniciar` | solo principal |
| Ubicación | `POST /ordenes-servicio/{id}/ubicacion` | solo principal |
| Avance | `POST /ordenes-servicio/{id}/avance` | solo principal |
| Cerrar | `POST /ordenes-servicio/{id}/finalizar` | solo principal |
| Subir evidencia | `POST /uploads/evidencias` | JWT |
| Reclamos | `GET/POST /reclamos` | GET con sesión / POST supervisor |
| Crear O.S. | `POST /supervisor/ordenes-servicio` | supervisor |
| Cuadrillas | `GET /supervisor/cuadrillas`, `/cuadrillas/{id}`, `PATCH /cuadrillas/{id}/personal` | supervisor (escritura) |
| Personal | `GET /supervisor/tecnicos`, `/tecnicos-disponibles` | supervisor |
| Catastro | `GET /sectores`, `/supervisor/elementos-red`, `/puntos-presion` | JWT |
| Presión | `GET /registros-presion/punto/{id}/ultimo` | JWT |
| Catálogos | `GET /catalogos/operacion` | JWT |

**Sesión:** el login devuelve `access_token`, `refresh_token` y
`user { id, nombre, rol, area }`. El access token dura 480 minutos por defecto;
el refresh, 30 días. La app renueva automáticamente ante un 401 (con bloqueo
para evitar bucles) y guarda el refresh rotado.

---

## 5. Verificación técnica realizada (2026-12-11)

### App móvil

| Comando | Resultado |
|---|---|
| `flutter analyze` | **Sin errores.** 92 avisos: 2 warnings + 90 infos. La mayoría son `deprecated_member_use` por `package:flutter/material.dart` en Flutter 3.50 y algunos `curly_braces`. |
| `flutter test --reporter compact` | **206 tests pasaron** en ~19 s (incluye las pruebas nuevas del número de medidor). |
| `dart run build_runner build` | **OK**: 24 `.freezed.dart` + 11 `.g.dart` generados con `build.yaml` acotado a `lib/data/models` y `lib/domain/models`. |

Warnings concretos:

- `lib/ui/features/os_detail/views/os_detail_view.dart:848` — parámetro `key` no usado.
- `test/features/supervisor/supervisor_os_view_model_test.dart:15` — parámetro `pendingReports` no usado.

### Backend

| Comando | Resultado |
|---|---|
| `pytest -q --maxfail=3` | **3 tests pasaron** y luego `ConnectionRefusedError` contra `127.0.0.1:5433`. No hay PostgreSQL/PostGIS de pruebas levantado. |
| `python -m compileall -q app tests` | **OK** tras los cambios de esquemas/routers/pruebas. |
| Estado de migraciones | 47 archivos en `alembic/versions/` (no hizo falta migración: se reutiliza la columna existente). |

> Para correr la suite completa del backend hace falta levantar el contenedor
> PostGIS descrito en `Hydra_Backend/README.md` (puerto 5433) o definir
> `TEST_DATABASE_URL` a una base de pruebas.

---

## 6. Hallazgos y brechas (priorizadas)

> Observaciones del análisis inicial. La brecha del número de medidor ya se
> atendió; el resto sigue pendiente de decisión.

### Alta prioridad (pueden romper flujos reales)

1. **Chofer obsoleto vs. operador de retroexcavadora**
   - Backend eliminó la figura de chofer (`6c91240d80e1_sin_choferes.py`) y
     agregó `OPERADOR_RETRO` + `operador` en la respuesta de cuadrillas.
   - La app sigue modelando `chofer` en `CuadrillaDto`, `GasfiteroDto`,
     `Cuadrilla`/`Gasfitero`, y lo muestra en:
     - `nueva_cuadrilla_modal.dart` / `nueva_cuadrilla_view_model.dart`.
     - `cuadrilla_detalle_view.dart` / `cuadrilla_detalle_view_model.dart`.
     - `os_execution_view.dart` (datos de la cuadrilla).
     - `os_excel_exporter.dart` (columna “Chofer”).
   - La app **no lee ni muestra `operador`** y `GasfiteroDto` ignora
     `puede_ser_operador`.
   - Impacto: no se puede ver/asignar al operador desde el celular; el Excel
     sale con la columna Chofer vacía; se sigue enviando `chofer_id` (hoy solo
     se acepta `null`).

2. **Filtro de cuadrillas por especialidad desactualizado**
   - `ReclamoDetalleViewModel.filtrarCuadrillasCompatibles()` exige que la
     especialidad de la cuadrilla coincida con `FORMATO_RECLAMO.related_code`.
   - El backend ya **no cruza formato con especialidad**: cualquier cuadrilla de
     Mantenimiento puede atender cualquier reclamo
     (`OrdenServicioService.validar_cuadrilla_para_orden`).
   - Impacto: la app puede ocultar cuadrillas válidas o mostrar “no hay
     cuadrillas disponibles” aunque el backend sí aceptaría la asignación.

3. **Validación de N.° de suministro distinta**
   - App: `^\d{4,8}$` y `maxLength: 8`.
   - Backend: `^\d{6,7}$` y completa a 7 dígitos con `zfill(7)`.
   - Impacto: un valor de 4–5 dígitos pasa la validación local y el backend
     responde 422.

4. **Errores de login mal mapeados**
   - `LoginViewModel` solo distingue 401/404/400. El backend usa:
     - **403** para cuenta `AUSENTE`/`RETIRADO` (con mensaje explicativo).
     - **429** para bloqueo por intentos fallidos.
   - Impacto: el usuario ve “Error de conexión. Intente nuevamente.” cuando en
     realidad su cuenta está ausente/bloqueada.

### Media prioridad (deuda/UX/contrato)

5. **La app no permite programar una O.S. para otro día.** El supervisor móvil
   envía `fecha_programacion = DateTime.now()` siempre. La asignación futura
   existe en la web, no en el celular.

6. **DTOs incompletos respecto al backend:**
   - `ReclamoDto` no trae `origen_solicitud`, `latitud` ni `longitud`.
   - `OsDto` no trae `operador_id`, `motivo_anulacion` ni
     `ubicacion_registrada_en`.
   - `CuadrillaDto` no trae `operador`.
   - `GasfiteroDto` no trae `puede_ser_operador`.
   - `SectorDto` conserva `reservorio_asociado`, que el backend ya no expone
     (inofensivo, pero es deuda).

7. **`SupervisorViewModel` sin manejo de error en cargas silenciosas.**
   `_cargarCuadrillas` y `_cargargasfiteros` no tienen `try/catch/finally`; si
   falla la red, `Future.wait` del refresco cada 30 s puede lanzar una excepción
   no controlada y dejar indicadores de carga colgados.

8. **`OsExecutionViewModel.submit()` devuelve `true` aunque falle el guardado
   local.** El `catch` informa que se intentará en segundo plano, pero si
   `insertPending` falla no hay garantía de que el reporte quedó guardado.
   Conviene distinguir “guardado en cola” de “error real”.

9. **Columna “Chofer” del Excel.** Debería pasar a “Operador” o eliminarse; hoy
   siempre sale vacía.

10. **`docs/integracion_api.md` está desactualizado.** Menciona endpoints
    `/ots/assigned`, `/analytics/*` y datos mock que ya no existen. Puede
    confundir en la próxima iteración.

### Baja prioridad / release

11. **Configuración Android de release:**
    - `applicationId = "com.example.hydra"`.
    - `release` firmado con la clave **debug**.
    - `android:usesCleartextTraffic="true"`.
    - `android:label="hydra"`.
    Son riesgos para publicar en tienda/producción.

12. **Privacidad:** `GET /reclamos` está disponible para cualquier usuario
    autenticado (incluido gasfitero) y devuelve nombre, teléfono, email y
    dirección de los solicitantes. Si no es intencional, restringirlo a
    supervisores o filtrar por cuadrilla.

13. **Deprecación de `package:flutter/material.dart`** en Flutter 3.50. No es
    bloqueante hoy, pero conviene planear la migración a `material_ui`.

---

## 7. Trabajo sin commitear detectado en la app

`git status` muestra cambios en curso (no los toqué):

- `lib/data/models/os_dto.dart` (+ campos O.T. y `supervisor_nombre`).
- `lib/domain/models/os.dart` (+ campos O.T. y firmas).
- `lib/data/repositories/os_repository.dart` (+ avance por pasos, dedupe de
  evidencias).
- `lib/data/services/api_endpoints.dart` / `os_api_service.dart` (+ `/avance`).
- `lib/data/repositories/auth_repository.dart` / `session_storage_service.dart`
  (+ área del usuario).
- `lib/ui/features/os_detail/*`, `os_execution/*`, `os_inbox/*` (ajustes de
  visualización/estado).
- `pubspec.yaml` (+ `location`).

También aparecen muchos archivos `*.freezed.dart` / `*.g.dart` marcados como
modificados **solo por fin de línea (LF/CRLF)**; no representan cambios reales.

**Recomendación:** antes de empezar los cambios nuevos, commitear (o al menos
revisar) este trabajo en curso para no mezclarlo con lo que venga.

---

## 8. Errores / limitaciones del análisis

- No se pudo ejecutar la suite completa del backend: falta PostgreSQL/PostGIS
  local en el puerto 5433 (`ConnectionRefusedError`).
- No se probó contra la base real de Supabase ni contra el backend desplegado en
  Render.
- No se revisó la web `Catastro_Web` (no está en el alcance de esta sesión).
- El análisis se basó en lectura de código y en las pruebas locales de la app.

---

## 9. Pendiente / decisiones que necesito del usuario

1. **¿Qué cambios quiere hacer?** (mantenimiento/O.S., distribución/O.T.,
   cuadrillas/personal, catastro/presión, login, exportaciones, otro).
2. ¿Se debe **eliminar el chofer** de la app y reemplazarlo por el operador de
   retro, o solo ocultarlo?
3. ¿El supervisor móvil debe poder **crear O.T.** o eso queda solo en la web?
4. ¿La app debe permitir **programar O.S. para días futuros**?
5. ¿La validación de suministro debe alinearse a 6–7 dígitos (backend) o se
   ampliará el backend a 4–8? Hay que decidir el contrato único.
6. ¿`GET /reclamos` debe restringirse a supervisores?

---

## 10. Siguiente paso

- Cambio de **“Número de medidor nuevo”** implementado y verificado en la app.
- Pendiente de revisión/commit por el usuario.
- Levantar PostgreSQL/PostGIS de pruebas para ejecutar `pytest` del backend.
- Decidir si el número de medidor debe ser obligatorio cuando la O.T. tenga
  `instalacion_agua = true` (hoy es opcional).

---

## 11. Bitácora de cambios

### 2026-12-11 — “Número de medidor nuevo” registrado por el técnico

**Hecho**
- Backend: `RegistrarAvanceRequest` y `FinalizarOrdenRequest` aceptan
  `codigo_medidor_nuevo`; el avance/cierre lo guardan solo para O.T. y una O.S.
  recibe 400. Auditoría y respuestas ya lo incluían.
- App: etiquetas cambiadas a **“Número de medidor nuevo”** en detalle y
  ejecución.
- App: campo editable en el Paso 1 de ejecución, solo para O.T.; se hidrata del
  borrador o de la orden.
- App: SQLite v13 (`codigo_medidor_nuevo` en `offline_sync_queue` y
  `offline_order_progress`), guardado en borrador, envío en `avance` y en el
  cierre/cola offline.
- Pruebas: 3 nuevas (O.T. envía medidor en avance, se guarda en cierre, O.S.
  rechaza el campo).
- Regeneración Freezed/JSON con `build.yaml` acotado a los modelos.

**Pendiente**
- Ejecutar `pytest` del backend con PostgreSQL/PostGIS.
- Decidir si el campo será obligatorio en O.T. con instalación de agua.

**Errores**
- El primer `build_runner` falló con `Missing implementation of
  visitDotShorthandPropertyAccess` por el analizador antiguo frente a Flutter
  3.50. Se corrigió limitando los builders a `lib/data/models` y
  `lib/domain/models`.
- Un test de migración 10→13 falló por `ALTER TABLE` duplicado; se corrigió con
  `_agregarColumnaSiFalta`.

**Siguiente paso**
- Revisión del usuario y commit; luego continuar con las brechas pendientes.

### 2026-12-11 — Análisis inicial

**Hecho**
- Lectura de estructura, configuración y dependencias de ambos proyectos.
- Revisión de arquitectura, flujos por rol, modelos, endpoints, seguridad y
  sincronización offline.
- Ejecución de `flutter analyze` y `flutter test` (203 tests verdes).
- Intento de `pytest` en backend (3 tests verdes; luego falta BD de pruebas).
- Creación de este `ESTADO.md` con el estado actual y los hallazgos.

**Pendiente**
- Definir los cambios solicitados y priorizarlos.
- Levantar PostgreSQL/PostGIS de pruebas para validar el backend.

**Errores**
- Suite del backend no ejecutable por falta de BD local en `127.0.0.1:5433`.

**Siguiente paso**
- Recibir los cambios concretos del usuario y registrar el plan en este archivo.

---

## 12. Plan del paso actual

### 2026-12-11 — “Número de medidor nuevo” registrado por el técnico

**Objetivo del usuario**
- Cambiar el texto visible “código de medidor nuevo” por **“Número de medidor
  nuevo”**.
- Que sea el **técnico** quien registre ese número al iniciar una O.T., no el
  supervisor.

**Decisiones de diseño**
- El campo se mostrará en el **Paso 1** del formulario de ejecución (hora de
  inicio + ubicación), solo para O.T.
- Será **opcional**, porque hay O.T. de “otro trabajo” que no instalan medidor.
- Se guardará en el borrador local y se enviará:
  - Al confirmar el Paso 1, como parte de `POST /ordenes-servicio/{id}/avance`.
  - Al cierre, dentro de `POST /ordenes-servicio/{id}/finalizar` (y en la cola
    offline).
- La clave técnica de la API seguirá siendo `codigo_medidor_nuevo` para no
  romper la web ni la base. Solo cambia la etiqueta visible.
- El backend aceptará el campo en `RegistrarAvanceRequest` y
  `FinalizarOrdenRequest`, únicamente para O.T. (una O.S. que lo envíe recibe
  400).

**Pasos pequeños**
1. Backend: esquemas + endpoints + auditoría + pruebas.
2. App: migración SQLite v13, modelo `PendingSyncReport`, caso de uso y
   repositorio.
3. App: ViewModel + UI del Paso 1 + etiquetas de detalle.
4. Regenerar Freezed, correr `flutter analyze` y `flutter test`, y revisar el
   backend con compilación/sintaxis.
5. Actualizar este archivo con el resultado.

- [x] Paso 1 — Backend
- [x] Paso 2 — Persistencia y contrato de la app
- [x] Paso 3 — UI y ViewModel
- [x] Paso 4 — Regeneración y pruebas
- [x] Paso 5 — Cierre del estado

#### Avance de los Pasos 2 y 3 (app) — 2026-12-11

- SQLite sube a versión **13**: nueva columna `codigo_medidor_nuevo` en
  `offline_sync_queue` y `offline_order_progress`.
- `saveDraft`, `insertPending` y `savePendingOrderProgress` guardan el número.
- `OsRepository.sendProgress`, `_enviarAvance`, `saveReportOffline` y el cuerpo
  de `finalizarOrden` lo envían al backend.
- `SaveOsReportUseCase` recibe `codigoMedidorNuevo`.
- `OsExecutionViewModel` tiene `numeroMedidorController`, lo hidrata del
  borrador o de la O.T., lo guarda en el borrador, lo manda al confirmar el
  Paso 1 y lo incluye en el cierre.
- UI: campo **“Número de medidor nuevo”** en el Paso 1, solo para O.T.; se
  cambiaron las etiquetas de detalle y ejecución.
- No se añadió el campo a `PendingSyncReport` para evitar regenerar Freezed
  innecesariamente; el cierre lee el valor directamente del mapa SQLite.

#### Avance del Paso 1 (backend) — 2026-12-11

- `RegistrarAvanceRequest` y `FinalizarOrdenRequest` aceptan
  `codigo_medidor_nuevo` (máx. 50, vacío → `null`).
- `POST /ordenes-servicio/{id}/avance` guarda el número si la orden es O.T.;
  una O.S. que lo envíe recibe **400**.
- `POST /ordenes-servicio/{id}/finalizar` también lo guarda/corrige, solo O.T.
- Pruebas actualizadas: flujo completo de O.T. (avance + cierre) y rechazo en
  O.S.
- Verificación: `python -m compileall -q app tests` → OK.
- Pendiente: no se pudo ejecutar `pytest` (falta PostgreSQL/PostGIS local).

#### Verificación final — 2026-12-11

- `flutter analyze`: **sin errores**; se mantienen los 2 warnings preexistentes.
- `flutter test`: **206 tests pasan** (203 anteriores + 3 nuevos).
- `python -m compileall -q app tests` del backend: **OK**.
- Pruebas nuevas: el técnico registra el medidor en el avance de la O.T., se
  conserva/corrige al cerrar y una O.S. no puede registrar ese campo.
- Nota de herramienta: el primer `build_runner` falló porque el analizador
  antiguo no soporta la sintaxis de Flutter 3.50; se solucionó con `build.yaml`
  limitando Freezed/JSON a los modelos. Los archivos generados quedaron
  restaurados.
