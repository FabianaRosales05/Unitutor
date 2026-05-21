# UniTutor - Sistema Integrado de Tutorias

Aplicacion web academica para gestionar tutorias universitarias entre estudiantes y tutores. Esta version usa HTML5, CSS3, JavaScript vanilla, Firebase Authentication y Cloud Firestore, con respaldo local para continuidad cuando Firebase no esta disponible.

## Funcionalidades principales

- Inicio de sesion limpio, sin autocompletar usuarios ni contrasenas.
- Registro de usuarios reales con correo institucional `@unisabaneta.edu.co`.
- Consentimiento Habeas Data obligatorio antes del acceso.
- Panel de tutor con gestion de disponibilidad, solicitudes, calendario y cancelaciones.
- Seccion de materias del tutor para seleccionar, editar, guardar y visualizar materias impartidas.
- Persistencia de materias en el perfil `users/{uid}` y relacion `tutorSubjects/{uid}` en Firestore.
- Catalogo de materias en `subjects/{subjectId}` y respaldo local en el navegador.
- Solicitud, cancelacion, notificaciones, resenas, reportes y perfil editable.
- Arranque local oficial mediante un unico archivo: `iniciar unitutor.bat`.

## Estructura del proyecto

```text
UniTutor_Entrega/
  index.html              Interfaz principal del sistema
  style.css               Estilos responsive del sistema
  script.js               Logica principal, validaciones, Firebase y persistencia
  firestore.rules         Reglas sugeridas para Cloud Firestore
  iniciar unitutor.bat    Unico archivo oficial de inicio
  UNITUTOR.zip            Paquete de entrega actualizado
  documentos a entregar/  Documentacion academica
```

## Ejecucion local en Windows

1. Abre la carpeta `UniTutor_Entrega`.
2. Ejecuta `iniciar unitutor.bat`.
3. El script detecta Python, libera el puerto oficial `5500`, inicia el servidor local desde esta carpeta y abre la aplicacion.

URL local:

```text
http://localhost:5500/index.html
```

El login abre vacio. No se incluyen credenciales temporales ni usuarios prellenados.

## Firebase

1. Entra a Firebase Console.
2. Crea o abre el proyecto configurado para UniTutor.
3. Habilita Authentication con proveedor Email/Password.
4. Crea Cloud Firestore.
5. Publica el contenido de `firestore.rules` en Rules.
6. Registra usuarios reales desde la pantalla de registro de UniTutor.

## Colecciones Firestore usadas

```text
users/{uid}
  name, email, role, career, semester, avg, rating
  subjects, modality, availability, bio
  habeasDataAccepted, habeasDataAcceptedAt, habeasDataVersion

subjects/{subjectId}
  name, active, updatedAt

tutorSubjects/{uid}
  tutorId, subjects, updatedAt

habeasDataConsents/{uid}
  userId, email, accepted, version, source, acceptedAt

tutoringRequests/{requestId}
  studentId, studentName, tutorId, tutorName, subject
  date, time, modality, notes, status, createdAt, updatedAt

tutoringSessions/{sessionId}
  requestId, studentId, student, tutorId, subject
  date, time, modality, status, createdAt, updatedAt

notifications/{notificationId}
  userId, type, icon, color, title, message, read, createdAt

availabilitySlots/{slotId}
  tutorId, studentId, requestId, date, time, modality, status

reviews/{reviewId}
  tutoringId, studentId, tutorId, rating, comment, createdAt
```

## Validaciones

Las validaciones estan centralizadas en `script.js` mediante `VALIDATION_RULES` y atributos `data-validate` en HTML. Incluyen campos obligatorios, correo institucional, contrasena segura, fechas futuras, rangos academicos, texto seguro y aceptacion de Habeas Data.

## Notas de entrega

- `iniciar unitutor.bat` es el unico arranque oficial.
- Los archivos `.bat` duplicados u obsoletos fueron retirados.
- El sistema no muestra ni contiene credenciales temporales para iniciar sesion.
- Los tutores deben registrar o iniciar sesion con una cuenta real y guardar sus materias desde el panel de tutor.

