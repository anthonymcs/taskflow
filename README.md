# TaskFlow

Aplicación Flutter de gestión de tareas académicas organizada con arquitectura **MVVM**, navegación declarativa (`go_router`), gestión de estado (`provider`), consumo de API REST (`dio`) y persistencia ligera de preferencias (`shared_preferences`).

## TaskFlow

- **Problema:** Necesito organizar actividades académicas y saber cuáles faltan por completar.
- **Usuario objetivo:** Estudiante que planifica entregas semanales.
- **Funcionalidades principales:**
  - Listado remoto de tareas con estados de carga, éxito, vacío y error recuperable.
  - Navegación a pantalla de detalle (`/task/:id`) con control seguro para identificadores inexistentes.
  - Creación de nuevas tareas mediante formulario validado (`/new`) con prioridad y fecha límite opcional.
  - Ciclo CRUD completo contra API REST (`GET`, `POST`, `PATCH`, `DELETE`) con confirmación antes de eliminar y protección contra envíos duplicados (`isSaving`).
  - Búsqueda por título insensible a mayúsculas, filtro **Solo pendientes**, estado sin coincidencias y botón **Limpiar filtros**.
  - Preferencia local del nombre de usuario en `/settings` persistida entre reinicios.

## Requisitos

- **Flutter SDK** compatible con Dart `^3.13.7` (probado con Flutter 3.50.1 / Dart 3.14.0).
- **Git** para clonar el repositorio.
- Un dispositivo de destino:
  - **Android:** Android SDK + emulador o dispositivo físico con depuración USB.
  - **Web:** Microsoft Edge o Google Chrome.
  - **Windows desktop:** Modo de desarrollador habilitado en Windows (`start ms-settings:developers`) si se compila con plugins nativos.

## Instalación

```bash
git clone https://github.com/anthonymcs/taskflow.git
cd taskflow
flutter pub get
flutter run
```

Para ejecutar en navegador web:

```bash
flutter run -d edge
# o fijando puerto para comprobar persistencia de shared_preferences en web:
flutter run -d edge --web-port=8080
```

## Arquitectura

TaskFlow sigue el patrón **MVVM** organizado por funcionalidad (`features/tasks`) y recursos compartidos (`app`, `core`):

```text
View (Screens / Widgets)
  └── escucha estado y envía acciones
ViewModel (TasksViewModel · ChangeNotifier / Provider)
  └── solicita datos y coordina estados (isLoading, isSaving, errorMessage, filtros)
Repository (TaskRepository → RemoteTaskRepository / LocalTaskRepository)
  └── traduce errores técnicos (DioException / FormatException) a TaskFailure
Service (TaskApiService · Dio)
  └── ejecuta peticiones HTTP GET / POST / PATCH / DELETE
API REST (https://jsonplaceholder.typicode.com)
```

### Estructura de archivos

```text
lib/
├── main.dart                                  # Inyección de RemoteTaskRepository y TasksViewModel con Provider
├── app/
│   └── taskflow_app.dart                      # MaterialApp.router y rutas GoRouter (/, /new, /task/:id, /settings)
├── core/
│   ├── app_theme.dart                         # ThemeData centralizado (ColorScheme.fromSeed)
│   ├── task_failure.dart                      # Excepción de dominio con mensajes comprensibles para la UI
│   ├── user_preferences.dart                  # Lectura/escritura asíncrona en SharedPreferencesAsync (user_name)
│   └── settings_screen.dart                   # Pantalla de configuración para guardar el nombre local
└── features/tasks/
    ├── domain/
    │   └── task.dart                          # Modelo Task (fromJson, toJson, copyWith)
    ├── data/
    │   ├── task_repository.dart               # Contrato abstracto TaskRepository
    │   ├── remote_task_repository.dart        # Repositorio remoto + traducción de errores a TaskFailure
    │   ├── local_task_repository.dart         # Repositorio en memoria para pruebas locales
    │   └── task_api_service.dart              # Cliente Dio contra JSONPlaceholder
    └── presentation/
        ├── tasks_view_model.dart              # Estado de lista, CRUD, isLoading, isSaving, búsqueda y filtros
        ├── task_list_screen.dart              # Listado principal, saludo, estados asíncronos y botón Nueva tarea
        ├── task_search_controls.dart          # Barra de búsqueda, switch Solo pendientes y Limpiar filtros
        ├── task_detail_screen.dart            # Detalle de tarea, cambio de estado, editar título y eliminar
        └── task_form_screen.dart              # Formulario validado con título, descripción, prioridad y fecha opcional
```

### Rutas declaradas (`GoRouter`)

| Ruta | Pantalla | Propósito |
| --- | --- | --- |
| `/` | `TaskListScreen` | Listado remoto, búsqueda, filtros y acceso a crear/configuración. |
| `/new` | `TaskFormScreen` | Formulario validado para crear una tarea (`TaskDraft`). |
| `/task/:id` | `TaskDetailScreen` | Detalle de la tarea, cambio de estado, edición (`PATCH`) y eliminación (`DELETE`). |
| `/settings` | `SettingsScreen` | Configuración de la preferencia local `user_name`. |

## Alcance, historias de usuario y modelo de datos

### Historias de usuario y criterios de aceptación

1. Como estudiante, quiero listar mis tareas para ver qué debo hacer.
   Criterio: la lista muestra título, prioridad y estado de cada tarea.
2. Como estudiante, quiero abrir una tarea para leer su descripción.
   Criterio: al tocar una tarjeta aparece el detalle de la tarea elegida.
3. Como estudiante, quiero crear una tarea para registrar un pendiente.
   Criterio: el formulario guarda una tarea válida y la lista la muestra.
4. Como estudiante, quiero editar una tarea para corregir sus datos.
   Criterio: los cambios guardados aparecen en lista y detalle.
5. Como estudiante, quiero eliminar una tarea terminada para limpiar la lista.
   Criterio: después de confirmar, la tarea desaparece de la lista.

### Modelo de datos (`Task`)

- `id` (`int`): identificador único.
- `title` (`String`): título de la tarea.
- `description` (`String`): descripción detallada (valor por defecto `'Sin descripción (API)'` cuando proviene de la API).
- `priority` (`String`): `'Alta'`, `'Media'` o `'Baja'` (valor por defecto `'Sin prioridad (API)'` cuando proviene de la API).
- `isCompleted` (`bool`): estado de finalización (mapeado desde `completed` en JSON).
- `userId` (`int`): identificador del usuario de prueba (`1`).

### Requisitos no funcionales

- La navegación cuenta con textos comprensibles y etiquetas accesibles (`tooltip`, `semanticLabel`).
- Un `id` inexistente en `/task/:id` muestra el mensaje *"No se encontró esta tarea."* en vez de cerrar la aplicación.

## API y limitaciones

- **URL base:** `https://jsonplaceholder.typicode.com`
- **Endpoints utilizados:**
  - `GET /todos?userId=1` — listar las tareas del usuario de prueba.
  - `POST /todos` — crear una tarea enviando `title`, `completed` (`false`) y `userId`.
  - `PATCH /todos/:id` — actualizar `title` y `completed`.
  - `DELETE /todos/:id` — eliminar una tarea tras confirmación del usuario.
- **Campos JSON recibidos:** `userId` (`int`), `id` (`int`), `title` (`String`) y `completed` (`bool`).
- **Valores completados localmente:** `description` (`'Sin descripción (API)'`) y `priority` (`'Sin prioridad (API)'`), ya que la API de práctica no incluye estos campos.

### Limitaciones conocidas

1. **Persistencia simulada en JSONPlaceholder:** JSONPlaceholder **simula las operaciones de escritura** (`POST`, `PATCH` y `DELETE`). Aunque responde con códigos HTTP exitosos (`201`/`200`) y TaskFlow refleja el cambio inmediatamente en memoria y mediante `SnackBar`, **los cambios no se persisten en el servidor**. Al recargar manualmente o reiniciar la app, una nueva consulta `GET /todos?userId=1` trae nuevamente los datos originales.
2. **Preferencia local sin autenticación:** `shared_preferences` (`user_name`) guarda únicamente una **preferencia local no sensible y no representa una sesión autenticada**. No se guardan contraseñas ni tokens en texto plano.
3. **Cambio de estado (`toggleCompleted`):** actualiza el estado localmente en el repositorio y en la interfaz hasta la próxima recarga remota.

## Estados asíncronos, manejo de errores, preferencias y accesibilidad

### Estados asíncronos

1. **Carga (`isLoading = true`):** muestra `CircularProgressIndicator` centrado y deshabilita el botón de recarga.
2. **Éxito:** renderiza `TaskSearchControls` y la lista de tareas con `RefreshIndicator`.
3. **Vacío remoto (`isEmpty = true`):** muestra *"Todavía no hay tareas para mostrar."* con botón **Actualizar** (diferenciado de *"No hay resultados para estos filtros."* cuando el filtro no arroja coincidencias).
4. **Error (`errorMessage != null`):** muestra icono `Icons.error_outline`, mensaje traducido desde `TaskFailure` y botón **Reintentar** para recuperarse sin reiniciar la app.

### Manejo de errores y resiliencia (`TaskFailure`)

`RemoteTaskRepository` traduce los errores técnicos en mensajes claros (`lib/core/task_failure.dart`):

- **Tiempo de espera agotado (`connectionTimeout` / `sendTimeout` / `receiveTimeout`):** `"El servidor tardó demasiado."`
- **Respuesta HTTP de error (4xx / 5xx):** `"La API respondió con HTTP <código>."`
- **Sin conexión o fallo de red:** `"Revisa tu conexión a internet."`
- **Formato JSON inesperado (`FormatException`):** `"La API devolvió datos inesperados."`
- **Control de envíos duplicados (`isSaving`):** deshabilita botones de guardado/edición/eliminación durante peticiones activas y los rehabilita siempre en `finally`. Las operaciones idempotentes (`PATCH` y `DELETE`) ofrecen acción **Reintentar** en el `SnackBar`.

### Búsqueda, filtros y accesibilidad básica

- `TasksViewModel.visibleTasks` filtra sobre `tasks` sin sobrescribir la lista original.
- Combina búsqueda por texto sin distinguir mayúsculas y el interruptor **Solo pendientes**, con botón **Limpiar filtros** para restaurar la lista completa.
- Todos los botones de icono incluyen `tooltip` (`Actualizar tareas`, `Configuración`, `Borrar búsqueda`, `Crear nueva tarea`), los iconos de estado incluyen `semanticLabel` y el estado se comunica con texto e icono sin depender únicamente del color.

## Pruebas

Comandos de verificación de calidad (sin requerir conexión a internet):

```bash
dart format lib test
flutter analyze
flutter test
```

### Suites automatizadas (`test/`)

- **`test/fake_task_repository.dart`**: implementación fake en memoria de `TaskRepository` que permite simular éxito, vacío, carga pendiente (`Completer`) y errores (`TaskFailure`).
- **`test/task_model_test.dart`**: valida `Task.fromJson()`, valores por defecto, `toJson()` y `copyWith()`.
- **`test/tasks_view_model_test.dart`**: valida estado vacío, carga exitosa, captura de `TaskFailure`, ciclo CRUD liberando `isSaving` y lógica de búsqueda/filtros/limpieza.
- **`test/task_widgets_test.dart`**: valida formulario (título vacío y menor a 3 caracteres), estado vacío, indicador de carga, pantalla de error con **Reintentar** y filtrado/limpieza en `TaskListScreen`.
- **`test/user_preferences_test.dart`**: valida valor inicial `'Estudiante'` y guardado en `SettingsScreen`.
- **`test/widget_test.dart`**: comprueba el arranque de `TaskFlowApp` con `LocalTaskRepository`.

### Lista de verificación de entrega

- [x] La app inicia y consulta la API (`GET /todos?userId=1`).
- [x] Lista y detalle muestran la tarea correcta (y un `id` inexistente muestra mensaje seguro).
- [x] Crear, editar y eliminar muestran éxito o error y evitan envíos duplicados.
- [x] Reintentar recupera una carga fallida y distingue error de red vs HTTP.
- [x] Filtros, búsqueda, accesibilidad básica y preferencias locales funcionan.
- [x] `dart format lib test`, `flutter analyze` (0 errores/advertencias) y `flutter test` (15 pruebas aprobadas) terminan correctamente.

## Capturas

Flujos principales verificables en la aplicación (evidencia preparada para el paquete de entrega final):

| Flujo | Ruta / Pantalla | Qué se evidencia |
| --- | --- | --- |
| Listado y búsqueda | `/` (`TaskListScreen`) | Saludo personalizado, tarjetas con prioridad y estado, filtros activos y recuperación con **Limpiar filtros**. |
| Detalle y CRUD | `/task/:id` (`TaskDetailScreen`) | Descripción completa, edición de título (`PATCH`) y diálogo de confirmación para eliminar (`DELETE`). |
| Formulario validado | `/new` (`TaskFormScreen`) | Validación de título, selector de prioridad, fecha límite opcional y creación (`POST`). |
| Manejo de errores | `/` (`TaskListScreen`) | Mensajes diferenciados de `TaskFailure` (red vs HTTP) con icono y botón **Reintentar**. |
| Preferencias locales | `/settings` (`SettingsScreen`) | Guardado y persistencia del nombre del estudiante tras reiniciar la app. |
