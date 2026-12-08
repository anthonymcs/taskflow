# taskflow

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Alcance de TaskFlow

Problema: necesito organizar actividades académicas y saber cuáles faltan.
Usuario objetivo: estudiante que planifica entregas semanales.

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

### Modelo de datos

Task: id (entero único), title (texto), description (texto), priority (Alta, Media o Baja), isCompleted (verdadero/falso), userId (entero que identifica al usuario de prueba).

### Pantallas previstas

- Lista: tarjetas de tareas y acción para crear.
- Detalle: información completa y futuras acciones de editar o eliminar.
- Formulario: campos de título, descripción y prioridad.

### Requisitos no funcionales

- La navegación debe tener textos comprensibles.
- Un id inexistente debe mostrar un mensaje en vez de cerrar la app.

### Contrato de API que necesitaremos

- GET /tasks: listar tareas
- GET /tasks/:id: consultar detalle
- POST /tasks: crear tarea
- PATCH /tasks/:id: actualizar tarea
- DELETE /tasks/:id: eliminar tarea

La API concreta se elegirá después. Estas rutas son requisitos, no direcciones de un servidor ya conectado.

## API de tareas

- **URL base:** `https://jsonplaceholder.typicode.com`
- **Endpoint consultado:** `GET /todos`
- **Parámetro de filtro:** `userId=1` (consulta las tareas asignadas al usuario 1 para delimitar los resultados de prueba).
- **Campos recibidos de la API:**
  - `userId` (int): Identificador del usuario.
  - `id` (int): Identificador único de la tarea.
  - `title` (String): Título o descripción corta de la tarea.
  - `completed` (bool): Estado de finalización remoto (mapeado a `isCompleted`).
- **Valores completados por defecto en TaskFlow:**
  - `description`: `'Sin descripción (API)'` (la API externa no incluye campo de descripción detallada).
  - `priority`: `'Sin prioridad (API)'` (la API externa no incluye clasificación de prioridad).
- **Comportamiento de persistencia:** El cambio de estado mediante el botón de la interfaz es local y temporal en memoria; al reiniciar la aplicación los datos se vuelven a solicitar a la API remota.

## Estados asíncronos en TaskFlow

La aplicación maneja cuatro estados asíncronos bien diferenciados para la consulta remota:

1. **Carga (`isLoading = true`)**:
   - Mientras la petición HTTP hacia `/todos` está en curso, se muestra un indicador visual central (`CircularProgressIndicator`) y se bloquea el botón de recargar en el AppBar para evitar peticiones redundantes.
   - *Cómo provocarlo:* Se produce automáticamente al iniciar la app o al pulsar el botón de actualizar con una conexión lenta o simulada.
2. **Éxito (tareas disponibles)**:
   - Al completarse la petición con código HTTP 200 y una lista con datos, se renderizan las tarjetas correspondientes con su título, prioridad y estado.
   - *Cómo provocarlo:* Iniciar la aplicación con conectividad normal a internet y `userId = 1`.
3. **Vacío (`isEmpty = true`)**:
   - La petición responde exitosamente (HTTP 200), pero la lista devuelta no contiene tareas (`_tasks.isEmpty`). Se muestra el mensaje *"Todavía no hay tareas para mostrar."* y un botón *"Actualizar"*.
   - *Cómo provocarlo:* Configurar temporalmente `userId = 9999` (o un usuario sin tareas) en `TaskApiService`.
4. **Error (`errorMessage != null`)**:
   - Ocurre cuando la petición falla por falta de internet, timeout o error de servidor. Se limpia la lista anterior, se presenta el mensaje *"No se pudieron cargar las tareas."* y el botón *"Reintentar"*.
   - *Cómo provocarlo:* Desactivar la conexión a internet en el dispositivo o emulador y presionar actualizar.
   - **Recuperación:** Al reanudar la conexión y pulsar *"Reintentar"*, el ViewModel ejecuta nuevamente `loadTasks()` y recupera las tareas sin reiniciar la aplicación.

## Operaciones CRUD y persistencia simulada

TaskFlow implementa el ciclo completo de operaciones HTTP contra `https://jsonplaceholder.typicode.com`:

- **Listar (`GET /todos?userId=1`)**: consulta las tareas del usuario de prueba.
- **Crear (`POST /todos`)**: envía `title`, `completed` (`false`) y `userId` desde el formulario *"Nueva tarea"*. Los campos `description` y `priority` se conservan localmente en el estado de la aplicación porque la API de práctica no los almacena.
- **Editar (`PATCH /todos/:id`)**: actualiza el título (y estado) de una tarea desde la pantalla de detalle tras confirmar en el diálogo *"Editar título"*.
- **Eliminar (`DELETE /todos/:id`)**: solicita confirmación mediante un diálogo antes de eliminar la tarea del servidor y del listado local.

### Nota sobre JSONPlaceholder (persistencia simulada)

JSONPlaceholder es una API REST de práctica que **simula las operaciones de escritura** (`POST`, `PATCH` y `DELETE`). Aunque responde con códigos HTTP exitosos (`201`/`200`) y devuelve la representación esperada —lo que permite actualizar la lista en memoria y confirmar cada operación mediante un `SnackBar`—, **los cambios no se persisten realmente en el servidor**. Al recargar manualmente la lista o reiniciar la aplicación, una nueva petición `GET /todos?userId=1` vuelve a cargar los datos originales.

## Manejo de errores y resiliencia

TaskFlow traduce los errores técnicos en mensajes comprensibles mediante la excepción de dominio `TaskFailure` (`lib/core/task_failure.dart`):

- **Tiempo de espera agotado (`connectionTimeout` / `sendTimeout` / `receiveTimeout`)**: `"El servidor tardó demasiado."`
- **Respuesta HTTP de error (4xx / 5xx)**: `"La API respondió con HTTP <código>."`
- **Sin conexión o error de red**: `"Revisa tu conexión a internet."`
- **Formato JSON inesperado (`FormatException`)**: `"La API devolvió datos inesperados."`
- **Control de envíos duplicados (`isSaving`)**: durante operaciones `POST`, `PATCH` y `DELETE` se deshabilitan los botones de guardado/acción y se rehabilitan siempre en `finally`, evitando peticiones duplicadas o pantallas bloqueadas.
- **Recuperación**: la pantalla de error incluye icono, mensaje descriptivo y botón **Reintentar** para recuperar el listado sin reiniciar la app; las operaciones idempotentes (`PATCH` y `DELETE`) también ofrecen reintento desde el `SnackBar`.

## Pruebas automatizadas

Las pruebas de TaskFlow se ejecutan localmente sin depender de internet gracias a un repositorio en memoria (`test/fake_task_repository.dart`):

- **`test/task_model_test.dart`**: valida `Task.fromJson()`, valores por defecto para campos ausentes, `toJson()` y `copyWith()`.
- **`test/tasks_view_model_test.dart`**: comprueba estado vacío, carga exitosa, manejo de `TaskFailure` y operaciones CRUD con control de `isSaving`.
- **`test/task_widgets_test.dart`**: verifica validación del formulario (título vacío y corto) y los estados de la lista (vacío, indicador de carga y pantalla de error con botón **Reintentar**).
- **`test/widget_test.dart`**: comprueba el montaje inicial de `TaskFlowApp` con `LocalTaskRepository`.

Para ejecutar todas las pruebas:

```bash
flutter test
```

## Preferencias locales y persistencia ligera

TaskFlow utiliza el paquete `shared_preferences` mediante `SharedPreferencesAsync` (`lib/core/user_preferences.dart`) para recordar el nombre mostrado al usuario entre reinicios de la aplicación:

- **Clave almacenada**: `user_name` (valor inicial por defecto: `'Estudiante'`).
- **Pantalla de configuración (`/settings`)**: `lib/core/settings_screen.dart` permite editar y guardar el nombre de forma asíncrona, reflejándolo también en el encabezado de la lista de tareas (`Hola, <nombre>`).
- **Alcance y seguridad**: este dato es únicamente una **preferencia local no sensible y no representa una sesión autenticada**. JSONPlaceholder no requiere autenticación, por lo que no se almacenan contraseñas ni tokens en `shared_preferences` (en una API real, los tokens de sesión deben guardarse en almacenamiento seguro).

## Búsqueda, filtros y accesibilidad

TaskFlow calcula la lista visible (`TasksViewModel.visibleTasks`) sin modificar la colección original (`tasks`) obtenida del repositorio:

- **Búsqueda por título**: filtra sin distinguir mayúsculas ni minúsculas desde `TaskSearchControls` (`lib/features/tasks/presentation/task_search_controls.dart`) conservando el foco mediante `TextEditingController`.
- **Filtro de estado**: el interruptor **Solo pendientes** se combina con el texto de búsqueda.
- **Sin coincidencias y recuperación**: cuando los filtros no arrojan resultados se muestra `"No hay resultados para estos filtros."` (diferenciado del estado vacío remoto) y el botón **Limpiar filtros** restablece el texto, el interruptor y la lista completa.
- **Accesibilidad básica**: todos los botones de icono incluyen `tooltip` (`Actualizar tareas`, `Configuración`, `Borrar búsqueda`, `Crear nueva tarea`), los iconos de estado incluyen `semanticLabel` y el estado se comunica con texto e icono sin depender únicamente del color.
